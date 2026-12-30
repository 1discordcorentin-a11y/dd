-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_charge__trail_0.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r12 = (r9 > 0.0)
			r13 = mn(0.0, r6)
			r14 = r9
			r9 = D[10][3]
			r15 = r7
			r16 = r8
			if r10 then
				r8 = rsq(r4)
				r4 = r8
			else
				r4 = 0
			end
			r8 = r4
			if (not r10) then
				r8 = 0
			end
			K[7] = r8
			if r11 then
				r4 = rsq(r5)
				r14 = r4
			end
			r4 = r14
			if r12 then
				r14 = rsq(r7)
				r9 = r14
			end
			r14 = (r13 + (-0.0))
			r13 = clamp(r14, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[27] = r4
			if (not r12) then
				r15 = 0
			end
			K[8] = r15
			if (not r12) then
				r16 = 0
			end
			r15 = (r13 + r2)
			K[12] = r16
			if r10 then
				r16 = (r8 * D[8][1])
				K[22] = r16
			else
				K[22] = 0
			end
			if r10 then
				r16 = (r8 * D[9][1])
				K[18] = r16
			else
				K[18] = 0
			end
			if r11 then
				r16 = (r4 * D[8][2])
				K[15] = r16
			else
				K[15] = 0
			end
			if r11 then
				r16 = (r4 * D[9][2])
				K[21] = r16
			else
				K[21] = 0
			end
			if r10 then
				r10 = (r8 * D[10][1])
				K[7] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[27] = r11
			end
			if r12 then
				r11 = (r9 * D[8][3])
				r4 = r11
			else
				r4 = 0
			end
			K[9] = r4
			if r12 then
				r4 = (r9 * D[9][3])
				K[12] = r4
			end
			if r12 then
				r4 = (r9 * D[10][3])
				K[8] = r4
			end
			if (not r12) then
				K[9] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r4 = (r6 * 2.0)
			r9 = floor(r4)
			r4 = (r9 > 0.0)
			r11 = (r4 and 1.0 or 0.0)
			r4 = (r12 * 2.0)
			r10 = floor(r4)
			r4 = A.RandomAttr[3]
			r8 = (r10 < 0.0)
			r16 = (r8 and 1.0 or 0.0)
			r8 = (r10 > 0.0)
			r10 = (r8 and 1.0 or 0.0)
			r8 = (r9 < 0.0)
			r9 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r16)
			r16 = (r8 + r10)
			r10 = (0.0 - r9)
			r9 = (r10 + r11)
			r11 = (r4 * 2.0)
			r10 = floor(r11)
			r11 = (r16 * 0)
			r16 = (r6 + r12)
			r8 = (r6 + r4)
			r2 = (r12 + r4)
			r13 = (r3 + 0)
			r14 = (r9 * 0)
			r9 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r5 = A.InitRotateAttr[3]
			r17 = (r4 + (-0.5))
			r4 = fma(r16, 0.5, (-0.5))
			r16 = fma(r8, 0.5, (-0.5))
			r8 = fma(r2, 0.5, (-0.5))
			r2 = fma(r13, 0.04999995231628418, 1)
			r18 = (r10 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (r4 * 0)
			r4 = (r10 > 0.0)
			r10 = (r4 and 1.0 or 0.0)
			r4 = (r16 * 0)
			r16 = fma(r13, 0, 1)
			r20 = fma(r13, 0.04999995231628418, 1)
			r13 = (r8 * 0)
			r8 = fma(r18, 2.0, 0)
			r18 = (0.0 - r19)
			r19 = (r18 + r10)
			r18 = fma(r4, 2.0, 0)
			r4 = (r8 * r11)
			r10 = (r19 * 0)
			r19 = (r18 * r14)
			r21 = (r11 * r9)
			r11 = (r14 * r5)
			r14 = fma(r13, 2.0, 0)
			r13 = A.ScaleAttr[2]
			r22 = fma(r4, (-2.0), r8)
			r8 = (r10 * r7)
			r4 = fma(r19, (-2.0), r18)
			r18 = fma(r21, (-2.0), r9)
			r21 = (r3 >= 0)
			r9 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = fma(r8, (-2.0), r7)
			r8 = fma(r11, (-2.0), r5)
			r5 = (r6 + (-0.5))
			r6 = fma(r9, (-1), 1)
			r11 = fma(r9, (-1), 1)
			r7 = fma(r9, (-1), 1)
			r19 = (0.0 - r3)
			r23 = fma(r9, r19, r9)
			r19 = (r14 * r10)
			r10 = (r12 + (-0.5))
			r12 = fma(r5, 0.52359879016876221, r18)
			r18 = fma(r17, 1.5707963705062866, r8)
			r17 = fma(r16, r23, r11)
			r11 = fma(r19, (-2.0), r14)
			r19 = fma(r10, 1.5707963705062866, r21)
			r10 = fma(r22, r1, r12)
			r22 = A.ScaleAttr[3]
			r12 = fma(r4, r1, r18)
			r18 = fma(r2, r23, r6)
			r6 = fma(r20, r23, r7)
			r7 = fma(r3, 1, r17)
			r17 = fma(r11, r1, r19)
			r1 = cos(r10)
			r19 = fma(r3, 1.0499999523162842, r18)
			r18 = sin(r10)
			r10 = (r7 * r13)
			r7 = cos(r12)
			r13 = fma(r3, 1.0499999523162842, r6)
			r6 = sin(r12)
			r12 = sin(r17)
			r3 = (r15 * r19)
			r19 = cos(r17)
			K[13] = (r10 * D[3][3])
			r10 = (r18 * r7)
			r17 = (r1 * r6)
			r15 = (r13 * r22)
			K[30] = (r3 * D[3][2])
			r3 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r11 = (r6 * r18)
			r23 = (r1 * r7)
			r20 = (0.0 - r17)
			K[28] = fma(r12, r10, r20)
			K[23] = (r19 * r7)
			K[24] = (r15 * D[3][4])
			K[25] = (r19 * r6)
			K[26] = fma(r12, r11, r23)
			K[14] = fma(r12, r23, r11)
			K[29] = (r19 * r18)
			r18 = (0.0 - r10)
			K[11] = fma(r12, r17, r18)
			K[20] = (r19 * r1)
			K[17] = (0.0 - r12)
			r12 = (r3 * D[4][1])
			r1 = (r3 * D[5][1])
			r19 = fma(r22, D[4][2], r12)
			r12 = (r3 * D[6][1])
			r3 = fma(r22, D[5][2], r1)
			r1 = fma(r13, D[4][3], r19)
			r19 = fma(r22, D[6][2], r12)
			r12 = fma(r13, D[5][3], r3)
			K[10] = (r1 + D[4][4])
			r1 = fma(r13, D[6][3], r19)
			K[19] = (r12 + D[5][4])
			K[16] = (r1 + D[6][4])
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0.40000000596046448, r5)
			r5 = (K[13] * r8)
			r8 = (K[30] * r6)
			r6 = (r5 * K[28])
			r9 = (K[24] * r7)
			r7 = (r5 * K[26])
			r10 = fma(r8, K[23], r6)
			r6 = (r5 * K[29])
			r11 = (0.0 * r5)
			r5 = fma(r8, K[25], r7)
			r7 = fma(K[14], r9, r10)
			r10 = fma(r8, K[17], r6)
			r6 = fma(K[11], r9, r5)
			r5 = (0.0 + r7)
			r7 = fma(0.0, r8, r11)
			r8 = fma(K[20], r9, r10)
			r10 = (0.0 + r6)
			r6 = (r5 * K[22])
			r11 = (r5 * K[18])
			r12 = (0.0 + r8)
			r8 = fma(r10, K[15], r6)
			r6 = fma(0.0, r9, r7)
			r7 = (r5 * K[7])
			r5 = fma(r10, K[21], r11)
			r11 = fma(r12, K[9], r8)
			r8 = (r6 + 1.0)
			r6 = fma(r10, K[27], r7)
			r10 = fma(r12, K[12], r5)
			r5 = fma(K[10], r8, r11)
			r11 = fma(r12, K[8], r6)
			r6 = fma(K[19], r8, r10)
			r10 = (r5 * W[0][1])
			r12 = (r5 * W[1][1])
			r7 = fma(K[16], r8, r11)
			r8 = (r5 * W[2][1])
			r11 = (r5 * W[9][1])
			r9 = fma(r6, W[0][2], r10)
			r10 = fma(r6, W[1][2], r12)
			r12 = (r5 * W[3][1])
			r13 = fma(r6, W[2][2], r8)
			r8 = fma(r7, W[0][3], r9)
			r9 = fma(r7, W[1][3], r10)
			r10 = fma(r6, W[3][2], r12)
			r12 = fma(r7, W[2][3], r13)
			r13 = (r8 + W[0][4])
			r8 = (r9 + W[1][4])
			r9 = fma(r7, W[3][3], r10)
			r10 = (r12 + W[2][4])
			r12 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r9 + W[3][4])
			r9 = (r10 + 0.5)
			r10 = fma(r8, W[7][2], r12)
			r12 = fma(r8, W[6][2], r14)
			r8 = (r5 * W[11][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r9, W[7][3], r10)
			r10 = fma(r9, W[6][3], r12)
			r9 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[9][2], r11)
			r11 = fma(r6, W[8][2], r14)
			r6 = fma(r13, W[7][4], r5)
			r5 = fma(r13, W[6][4], r10)
			r13 = (1.0 / r6)
			r6 = fma(r7, W[11][3], r9)
			r9 = fma(r7, W[9][3], r8)
			r8 = fma(r7, W[8][3], r11)
			r7 = (r6 + W[11][4])
			r6 = (r9 + W[9][4])
			r9 = (r5 * r13)
			r13 = (r8 + W[8][4])
			r8 = (r9 * r7)
			r2 = r13
			r3 = r6
			r1 = r8
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

