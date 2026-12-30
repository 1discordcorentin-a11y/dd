-- oink.industries
-- lua source: lua/zarev/vp/za0452/ew0452_bullet__shock.lua
local H = ...
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = (r1 < 0.0010000000474974513)
			r9 = ((-0.074000599547213899) * r7)
			r10 = exp2(r9)
			r9 = fma((-19.495720694526682), r10, 19.495720694526682)
			r10 = (0.0 - r9)
			r9 = (r10 + r7)
			r10 = (r9 * 19.999995231629555)
			r9 = (r10 * 0)
			r10 = (r9 * 0)
			r11 = (r9 * (-1))
			r12 = (r9 * 0)
			r9 = ((-0.074000599547213899) * r7)
			r7 = exp2(r9)
			r9 = fma(r7, (-19.999995231629555), 19.999995231629555)
			r7 = fma(r9, r2, r10)
			r10 = fma(r9, r5, r11)
			r11 = fma(r9, r6, r12)
			r9 = (r1 * (-0.074000599547213899))
			r12 = exp2(r9)
			r9 = fma((-19.495720694526682), r12, 19.495720694526682)
			r12 = (0.0 - r9)
			r9 = (r1 + r12)
			r12 = (r9 * 19.999995231629555)
			r9 = (r12 * 0)
			r12 = (r9 * 0)
			r13 = (r9 * (-1))
			r14 = (r9 * 0)
			r9 = (r1 * (-0.074000599547213899))
			r1 = exp2(r9)
			r9 = fma(r1, (-19.999995231629555), 19.999995231629555)
			r1 = fma(r9, r5, r13)
			r13 = fma(r9, r6, r14)
			r14 = fma(r9, r2, r12)
			r12 = r14
			r14 = r1
			r1 = r13
			if r8 then
				r8 = (r2 * r2)
				r13 = fma(r5, r5, r8)
				r8 = fma(r6, r6, r13)
				r13 = rsq(r8)
				r8 = (r13 * r2)
				r2 = (r13 * r5)
				r5 = (r13 * r6)
				r6 = fma(r8, (-0.0010000000474974513), r7)
				r8 = fma(r2, (-0.0010000000474974513), r10)
				r2 = fma(r5, (-0.0010000000474974513), r11)
				r12 = r6
				r14 = r8
				r1 = r2
			end
			r2 = (0.0 - r12)
			r12 = (r7 + r2)
			r2 = (0.0 - r14)
			r14 = (r10 + r2)
			r2 = (0.0 - r1)
			r1 = (r11 + r2)
			r2 = (r12 * D[4][1])
			r8 = (r12 * D[5][1])
			r6 = (r12 * D[6][1])
			r12 = fma(r14, D[4][2], r2)
			r2 = fma(r14, D[5][2], r8)
			r8 = fma(r14, D[6][2], r6)
			r14 = fma(r1, D[4][3], r12)
			r12 = fma(r1, D[5][3], r2)
			r2 = fma(r1, D[6][3], r8)
			r1 = (0.0 + r14)
			r14 = (0.0 + r12)
			r12 = (0.0 + r2)
			r2 = (r3 >= 0)
			r8 = (r2 and 1.0 or 0.0)
			r2 = (r1 * r1)
			r6 = fma(r14, r14, r2)
			r2 = fma(r12, r12, r6)
			r6 = sqrt(r2)
			r2 = (r6 < 0.0010000000474974513)
			r6 = r1
			r1 = r14
			r14 = r12
			if r2 then
				r2 = (r7 * D[5][1])
				r12 = (r7 * D[6][1])
				r5 = (r7 * D[4][1])
				r13 = fma(r10, D[5][2], r2)
				r2 = fma(r10, D[6][2], r12)
				r12 = fma(r10, D[4][2], r5)
				r5 = fma(r11, D[5][3], r13)
				r13 = fma(r11, D[6][3], r2)
				r2 = fma(r11, D[4][3], r12)
				r12 = (0.0 + r5)
				r5 = (0.0 + r13)
				r13 = (0.0 + r2)
				r6 = r13
				r1 = r12
				r14 = r5
			end
			r5 = (r6 * r6)
			r12 = A.ScaleAttr[4]
			r13 = (r3 >= 0.49000000953674316)
			r2 = (r13 and 1.0 or 0.0)
			r13 = fma(r1, r1, r5)
			r5 = A.ScaleAttr[3]
			r9 = (0.0 - r2)
			r15 = fma(r8, r9, r8)
			r9 = fma(r14, r14, r13)
			r13 = (r3 + 0)
			r16 = rsq(r9)
			r9 = fma(r8, (-0.34999999403953552), 0.34999999403953552)
			r17 = fma(r8, (-0.34999999403953552), 0.34999999403953552)
			r18 = (r3 >= 1)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (r3 + (-0.49000000953674316))
			r3 = fma(r13, 1.4285713156180222, 0.34999999403953552)
			r20 = fma(r13, 0.95918365236820191, 0.34999999403953552)
			r21 = fma(r8, (-0.34999999403953552), 0.34999999403953552)
			r8 = fma(r13, 0.95918365236820191, 0.34999999403953552)
			r13 = A.ScaleAttr[2]
			r22 = (0.0 - r19)
			r23 = fma(r2, r22, r2)
			r22 = fma(0.33333337229061821, r18, 0.81999999284744263)
			r2 = fma(r3, r15, r9)
			K[21] = (r16 * r1)
			r1 = fma(r20, r15, r17)
			K[10] = (r16 * r14)
			r14 = fma(0.98039217519558508, r18, 1.0499999523162842)
			r17 = fma(0.33333337229061821, r18, 0.81999999284744263)
			r18 = fma(r8, r15, r21)
			r15 = (0.0 - W[16][3])
			r8 = (K[21] * r15)
			r15 = fma(r22, r23, r1)
			K[17] = (r16 * r6)
			r6 = (0.0 - W[16][1])
			r16 = (K[10] * r6)
			r6 = fma(r14, r23, r2)
			r2 = fma(r17, r23, r18)
			r23 = (0.0 - W[16][2])
			r18 = (0.0 - r8)
			r8 = fma(K[10], r23, r18)
			r23 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r14 = (0.0 - W[16][2])
			r22 = (K[17] * r14)
			r14 = (0.0 - W[16][3])
			r1 = (0.0 - r16)
			r16 = fma(K[17], r14, r1)
			r1 = fma(r19, 0.99000000953674316, r15)
			r15 = fma(r19, 1.5499999523162842, r6)
			r6 = (r8 * r8)
			r14 = fma(r19, 0.99000000953674316, r2)
			r19 = (0.0 - W[16][1])
			r2 = (0.0 - r22)
			r22 = fma(K[21], r19, r2)
			r19 = (r4 * r1)
			r4 = (r15 * r13)
			r13 = fma(r16, r16, r6)
			r6 = (r14 * r5)
			K[20] = (r19 * D[3][2])
			K[15] = (r4 * D[3][3])
			r4 = fma(r22, r22, r13)
			K[16] = (r6 * D[3][4])
			r6 = rsq(r4)
			r4 = fma(r7, r12, r23)
			r7 = fma(r10, r12, r18)
			r10 = fma(r11, r12, r17)
			r11 = (r4 * D[6][1])
			r17 = (r4 * D[4][1])
			r12 = (r4 * D[5][1])
			K[7] = (r22 * r6)
			K[19] = (r8 * r6)
			r8 = fma(r7, D[6][2], r11)
			K[18] = (r16 * r6)
			r16 = fma(r7, D[4][2], r17)
			r17 = (K[21] * K[7])
			r6 = fma(r7, D[5][2], r12)
			r12 = (K[10] * K[19])
			r7 = fma(r10, D[4][3], r16)
			r16 = (0.0 - r17)
			K[8] = fma(K[10], K[18], r16)
			r16 = fma(r10, D[5][3], r6)
			r6 = (0.0 - r12)
			K[13] = fma(K[17], K[7], r6)
			r6 = (K[17] * K[18])
			K[14] = (r7 + D[4][4])
			K[12] = (r16 + D[5][4])
			r16 = (0.0 - r6)
			K[9] = fma(K[21], K[19], r16)
			r16 = fma(r10, D[6][3], r8)
			K[11] = (r16 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0.6600000262260437, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[20] * r6)
			r6 = (K[15] * r8)
			r8 = (K[16] * r7)
			r7 = (K[17] * r6)
			r9 = fma(K[19], r5, r7)
			r7 = (K[21] * r6)
			r10 = (K[10] * r6)
			r6 = fma(K[18], r5, r7)
			r7 = fma(K[8], r8, r9)
			r9 = fma(K[7], r5, r10)
			r5 = fma(K[13], r8, r6)
			r6 = (r7 + K[14])
			r7 = (r5 + K[12])
			r5 = fma(K[9], r8, r9)
			r9 = (0.0 + r6)
			r6 = (0.0 + r7)
			r7 = (r5 + K[11])
			r5 = (r9 * W[0][1])
			r8 = (r9 * W[1][1])
			r10 = (r9 * W[2][1])
			r11 = (0.0 + r7)
			r7 = fma(r6, W[0][2], r5)
			r5 = (r9 * W[8][1])
			r12 = fma(r6, W[1][2], r8)
			r8 = fma(r6, W[2][2], r10)
			r10 = (r9 * W[3][1])
			r13 = fma(r11, W[0][3], r7)
			r7 = fma(r11, W[1][3], r12)
			r12 = fma(r11, W[2][3], r8)
			r8 = fma(r6, W[3][2], r10)
			r10 = (r13 + W[0][4])
			r13 = (r7 + W[1][4])
			r7 = (r12 + W[2][4])
			r12 = fma(r11, W[3][3], r8)
			r8 = (r10 * W[7][1])
			r14 = (r10 * W[6][1])
			r10 = (r7 + 0)
			r7 = (r12 + W[3][4])
			r12 = fma(r13, W[7][2], r8)
			r8 = fma(r13, W[6][2], r14)
			r14 = (r9 * W[11][1])
			r13 = fma(r10, W[7][3], r12)
			r12 = (r9 * W[9][1])
			r9 = fma(r10, W[6][3], r8)
			r8 = fma(r6, W[11][2], r14)
			r14 = fma(r7, W[7][4], r13)
			r13 = fma(r6, W[9][2], r12)
			r12 = (1.0 / r14)
			r14 = fma(r6, W[8][2], r5)
			r5 = fma(r7, W[6][4], r9)
			r7 = fma(r11, W[11][3], r8)
			r8 = fma(r11, W[9][3], r13)
			r13 = fma(r11, W[8][3], r14)
			r11 = (r7 + W[11][4])
			r7 = (r8 + W[9][4])
			r8 = (r5 * r12)
			r12 = (r13 + W[8][4])
			r13 = (r8 * r11)
			r4 = r12
			r2 = r7
			r1 = r13
			r3 = r11
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

