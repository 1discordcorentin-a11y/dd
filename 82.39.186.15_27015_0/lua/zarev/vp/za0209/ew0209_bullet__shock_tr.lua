-- oink.industries
-- lua source: lua/zarev/vp/za0209/ew0209_bullet__shock_tr.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.ScaleAttr[1]
			r4 = A.ScaleAttr[2]
			r5 = A.ScaleAttr[3]
			r6 = A.RandomAttr[2]
			r7 = A.RandomAttr[3]
			r8 = (r2 * 2.0)
			r9 = mn(0.0, r2)
			r10 = floor(r8)
			r8 = (r5 * 1)
			r5 = (r9 + (-0.0))
			r9 = clamp(r5, 0.0, 1.0)
			r5 = (r2 + r6)
			r11 = (r6 + r7)
			r12 = (r7 * 2.0)
			r13 = (r9 + r3)
			r3 = floor(r12)
			r12 = (r6 * 2.0)
			r9 = floor(r12)
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r2 + r7)
			r14 = (r4 * 1)
			r4 = fma(r5, 0.5, (-0.5))
			r5 = fma(r11, 0.5, (-0.5))
			K[7] = (r14 * D[3][3])
			r14 = (D[9][1] * D[9][1])
			r11 = (D[10][1] * D[10][1])
			r15 = (r9 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r5 * 0)
			r5 = (r3 < 0.0)
			r17 = (r5 and 1.0 or 0.0)
			r5 = (D[8][1] * D[8][1])
			r18 = (r9 > 0.0)
			r9 = (r18 and 1.0 or 0.0)
			r18 = fma(D[10][2], D[10][2], r11)
			r11 = (r3 > 0.0)
			r3 = (r11 and 1.0 or 0.0)
			r11 = fma(D[9][2], D[9][2], r14)
			r14 = (0.0 - r16)
			r16 = (r14 + r9)
			r9 = (0.0 - r17)
			r17 = (r9 + r3)
			r9 = A.InitRotateAttr[1]
			r3 = A.InitRotateAttr[2]
			r14 = A.InitRotateAttr[3]
			r19 = (r10 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r12 * 0)
			r12 = (r10 > 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = (r4 * 0)
			r4 = fma(D[8][2], D[8][2], r5)
			r5 = (0.0 - r20)
			r20 = (r5 + r10)
			r5 = fma(r15, 2.0, 0)
			r15 = fma(r19, 2.0, 0)
			r19 = (r17 * 0)
			r17 = (r20 * 0)
			r20 = fma(r12, 2.0, 0)
			r12 = (r16 * 0)
			r16 = fma(D[9][3], D[9][3], r11)
			r11 = fma(D[8][3], D[8][3], r4)
			r4 = (r15 * r19)
			r10 = sqrt(r11)
			r21 = (r5 * r17)
			r22 = (r20 * r12)
			r23 = (r19 * r3)
			r19 = (r17 * r14)
			r17 = (r12 * r9)
			r12 = r11
			r24 = r16
			r25 = fma(r22, (-2.0), r20)
			r20 = fma(r23, (-2.0), r3)
			r23 = fma(r19, (-2.0), r14)
			r14 = fma(r17, (-2.0), r9)
			r17 = (r2 + (-0.5))
			r2 = (r7 + (-0.5))
			r7 = fma(r21, (-2.0), r5)
			r21 = (r6 + (-0.5))
			r6 = fma(r17, 0, r14)
			r14 = fma(r2, 6.2831854820251465, r23)
			r23 = fma(r4, (-2.0), r15)
			r15 = fma(r21, 0, r20)
			r20 = fma(D[10][3], D[10][3], r18)
			r18 = fma(r25, r1, r6)
			r25 = sqrt(r20)
			r6 = fma(r7, r1, r14)
			r7 = sqrt(r16)
			r14 = fma(r23, r1, r15)
			r15 = A.ScaleAttr[4]
			r23 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r2 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r5 = A.LocalVecAttr[3]
			r9 = sin(r18)
			r19 = (r1 + D[2][4])
			r1 = cos(r18)
			r18 = cos(r6)
			r3 = (r13 * 1)
			r13 = sin(r6)
			K[24] = (r8 * D[3][4])
			K[18] = sin(r14)
			K[20] = (r7 > 0.0)
			K[11] = (r10 > 0.0)
			K[31] = (r3 * D[3][2])
			r3 = cos(r14)
			K[30] = (r25 > 0.0)
			r25 = (r9 * r18)
			r14 = (r13 * r1)
			r10 = (r9 * r13)
			r7 = (r1 * r18)
			r8 = (0.0 - r14)
			K[26] = fma(K[18], r25, r8)
			r8 = ((-0.074000599547213899) * r19)
			r6 = exp2(r8)
			r8 = fma((-19.495720694526682), r6, 19.495720694526682)
			r6 = (0.0 - r8)
			r8 = (r6 + r19)
			r6 = (r8 * 19.999995231629555)
			r8 = (r6 * 0)
			r6 = (r8 * 0)
			r22 = (r8 * (-1))
			r26 = (r8 * 0)
			r8 = ((-0.074000599547213899) * r19)
			r19 = exp2(r8)
			r8 = fma(r19, (-19.999995231629555), 19.999995231629555)
			r19 = fma(r8, r2, r6)
			r6 = r8
			if K[11] then
				r2 = rsq(r11)
				r12 = r2
			end
			K[8] = fma(K[18], r10, r7)
			r2 = r12
			if K[20] then
				r11 = rsq(r16)
				r24 = r11
			end
			K[28] = (r18 * r3)
			K[15] = (r13 * r3)
			K[16] = fma(K[18], r7, r10)
			r7 = fma(r8, r17, r22)
			r22 = fma(r8, r5, r26)
			r26 = r22
			r8 = r24
			if K[30] then
				r5 = rsq(r20)
				r6 = r5
			end
			r5 = (0.0 - r25)
			K[12] = fma(K[18], r14, r5)
			K[13] = (r9 * r3)
			r9 = fma(r19, r15, r23)
			if K[11] then
				K[33] = (r12 * D[8][1])
			end
			K[9] = (r1 * r3)
			if K[20] then
				K[27] = (r24 * D[8][2])
			end
			r1 = fma(r7, r15, r21)
			r7 = (r9 * D[4][1])
			r21 = fma(r22, r15, r4)
			if K[11] then
				r15 = (r12 * D[10][1])
				r26 = r15
			end
			K[17] = r26
			if K[11] then
				r26 = (r12 * D[9][1])
				r2 = r26
			end
			r26 = (r9 * D[5][1])
			K[29] = r2
			if (not K[11]) then
				K[29] = 0
			end
			r2 = fma(r1, D[4][2], r7)
			r7 = (r9 * D[6][1])
			r9 = r7
			if K[20] then
				K[23] = (r24 * D[9][2])
			end
			if (not K[11]) then
				K[17] = 0
			end
			r12 = fma(r1, D[5][2], r26)
			if K[30] then
				K[32] = (r6 * D[8][3])
			end
			r26 = fma(r21, D[4][3], r2)
			r2 = fma(r1, D[6][2], r7)
			if K[20] then
				r7 = (r24 * D[10][2])
				r9 = r7
			end
			K[10] = r9
			if K[30] then
				r9 = (r6 * D[9][3])
				r8 = r9
			end
			K[22] = r8
			if (not K[20]) then
				K[10] = 0
			end
			if (not K[30]) then
				K[22] = 0
			end
			r8 = fma(r21, D[5][3], r12)
			K[25] = (r26 + D[4][4])
			if K[30] then
				K[21] = (r6 * D[10][3])
			end
			K[19] = (r8 + D[5][4])
			r8 = fma(r21, D[6][3], r2)
			K[14] = (r8 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[7] * r8)
			r8 = (K[24] * r7)
			r7 = r8
			r9 = (K[31] * r6)
			r6 = (r5 * K[26])
			r10 = (r5 * K[8])
			r11 = r6
			r12 = fma(r9, K[28], r6)
			r6 = (0.0 * r5)
			r13 = fma(r9, K[15], r10)
			r10 = fma(K[16], r8, r12)
			r12 = r13
			if K[11] then
				r11 = K[33]
			end
			r14 = r11
			if (not K[11]) then
				r14 = 0
			end
			r11 = fma(K[12], r8, r13)
			r13 = fma(0.0, r9, r6)
			r6 = (0.0 + r10)
			r10 = (r5 * K[13])
			r5 = r14
			if K[20] then
				r12 = K[27]
			end
			r15 = r12
			if (not K[20]) then
				r15 = 0
			end
			r12 = (0.0 + r11)
			r11 = fma(0.0, r8, r13)
			r13 = (r6 * r14)
			r14 = (0.0 - r9)
			r9 = fma(K[18], r14, r10)
			r10 = fma(r12, r15, r13)
			r15 = fma(K[9], r8, r9)
			if K[20] then
				r7 = K[23]
			end
			r8 = r7
			if (not K[20]) then
				r8 = 0
			end
			r7 = (r6 * K[29])
			if K[30] then
				r5 = K[32]
			end
			r9 = r5
			if (not K[30]) then
				r9 = 0
			end
			r5 = (0.0 + r15)
			r15 = r9
			r13 = (r6 * K[17])
			r6 = fma(r12, r8, r7)
			r7 = fma(r5, r9, r10)
			r9 = (r11 + 1.0)
			if K[30] then
				r15 = K[21]
			end
			r11 = fma(r12, K[10], r13)
			r13 = fma(r5, K[22], r6)
			r6 = r15
			if (not K[30]) then
				r6 = 0
			end
			r15 = fma(K[25], r9, r7)
			r7 = fma(r5, r6, r11)
			r11 = fma(K[19], r9, r13)
			r13 = (r15 * W[11][1])
			r5 = (r15 * W[10][1])
			r6 = (r15 * W[9][1])
			r12 = (r15 * W[8][1])
			r15 = fma(K[14], r9, r7)
			r7 = fma(r11, W[11][2], r13)
			r13 = fma(r11, W[10][2], r5)
			r5 = fma(r11, W[9][2], r6)
			r6 = fma(r11, W[8][2], r12)
			r11 = fma(r15, W[11][3], r7)
			r7 = fma(r15, W[10][3], r13)
			r13 = fma(r15, W[9][3], r5)
			r5 = fma(r15, W[8][3], r6)
			r15 = (r11 + W[11][4])
			r11 = (r7 + W[10][4])
			r7 = (r13 + W[9][4])
			r13 = (r5 + W[8][4])
			r3 = r13
			r4 = r7
			r1 = r11
			r2 = r15
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

