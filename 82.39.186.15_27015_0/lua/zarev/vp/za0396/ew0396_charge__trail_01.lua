-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_charge__trail_01.lua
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
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r12 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			r13 = r2
			r2 = D[10][3]
			if r10 then
				r14 = rsq(r7)
				r7 = r14
			else
				r7 = 0
			end
			r14 = r7
			if (not r10) then
				r14 = 0
			end
			K[12] = r14
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r12 then
				r5 = rsq(r8)
				r13 = r5
			end
			r5 = r13
			r13 = (r9 + (-0.0))
			r9 = clamp(r13, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[27] = r7
			if (not r12) then
				r5 = 0
			end
			K[7] = r5
			if (not r12) then
				r2 = 0
			end
			r13 = (r9 + r6)
			K[9] = r2
			if r10 then
				r2 = (r14 * D[8][1])
				K[21] = r2
			else
				K[21] = 0
			end
			if r10 then
				r2 = (r14 * D[9][1])
				K[24] = r2
			else
				K[24] = 0
			end
			if r11 then
				r2 = (r7 * D[8][2])
				K[13] = r2
			else
				K[13] = 0
			end
			if r11 then
				r2 = (r7 * D[9][2])
				K[19] = r2
			else
				K[19] = 0
			end
			if r12 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[20] = r9
			if r12 then
				r9 = (r5 * D[9][3])
				K[9] = r9
			end
			if r10 then
				r10 = (r14 * D[10][1])
				K[12] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[27] = r11
			end
			if r12 then
				r11 = (r5 * D[10][3])
				K[7] = r11
			end
			if (not r12) then
				K[20] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r11 = (r4 * 2.0)
			r5 = floor(r11)
			r11 = (r5 > 0.0)
			r7 = (r11 and 1.0 or 0.0)
			r11 = A.RandomAttr[3]
			r10 = (r12 * 2.0)
			r14 = floor(r10)
			r10 = (r14 < 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r14 > 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = (r5 < 0.0)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r11 + (-0.5))
			r2 = (0.0 - r9)
			r9 = (r2 + r14)
			r14 = (0.0 - r5)
			r5 = (r14 + r7)
			r14 = (r11 * 2.0)
			r7 = floor(r14)
			r14 = (r9 * 0)
			r9 = (r4 + r12)
			r2 = (r4 + r11)
			r6 = (r12 + r11)
			r11 = (r3 + 0)
			r8 = (r5 * 0)
			r5 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r17 = fma(r9, 0.5, (-0.5))
			r9 = fma(r2, 0.5, (-0.5))
			r2 = fma(r6, 0.5, (-0.5))
			r6 = fma(r11, 0.04999995231628418, 1)
			r18 = (r7 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (r17 * 0)
			r17 = (r7 > 0.0)
			r7 = (r17 and 1.0 or 0.0)
			r17 = (r9 * 0)
			r9 = fma(r11, 0, 1)
			r20 = fma(r11, 0.04999995231628418, 1)
			r11 = (r2 * 0)
			r2 = fma(r18, 2.0, 0)
			r18 = (0.0 - r19)
			r19 = (r18 + r7)
			r18 = fma(r17, 2.0, 0)
			r17 = (r12 + (-0.5))
			r12 = (r2 * r14)
			r7 = (r19 * 0)
			r19 = (r18 * r8)
			r21 = fma(r11, 2.0, 0)
			r11 = A.ScaleAttr[2]
			r22 = (r14 * r5)
			r14 = (r8 * r16)
			r8 = fma(r12, (-2.0), r2)
			r2 = (r7 * r15)
			r12 = fma(r19, (-2.0), r18)
			r19 = fma(r22, (-2.0), r5)
			r5 = (r3 >= 0)
			r22 = (r5 and 1.0 or 0.0)
			r5 = fma(r2, (-2.0), r15)
			r2 = (r3 >= 1)
			r3 = (r2 and 1.0 or 0.0)
			r2 = fma(r14, (-2.0), r16)
			r14 = (r4 + (-0.5))
			r4 = fma(r22, (-1), 1)
			r16 = fma(r22, (-1), 1)
			r15 = fma(r22, (-1), 1)
			r18 = (0.0 - r3)
			r23 = fma(r22, r18, r22)
			r18 = (r21 * r7)
			r7 = fma(r14, 0.52359879016876221, r19)
			r14 = fma(r10, 1.5707963705062866, r2)
			r10 = fma(r9, r23, r16)
			r16 = fma(r18, (-2.0), r21)
			r18 = fma(r17, 1.5707963705062866, r5)
			r17 = fma(r8, r1, r7)
			r8 = A.ScaleAttr[3]
			r7 = fma(r12, r1, r14)
			r14 = fma(r6, r23, r4)
			r6 = fma(r20, r23, r15)
			r20 = fma(r3, 1, r10)
			r10 = fma(r16, r1, r18)
			r1 = cos(r17)
			r18 = fma(r3, 1.0499999523162842, r14)
			r14 = sin(r17)
			r17 = (r20 * r11)
			r20 = cos(r7)
			r11 = fma(r3, 1.0499999523162842, r6)
			r6 = sin(r7)
			r7 = sin(r10)
			r3 = (r13 * r18)
			r18 = cos(r10)
			K[10] = (r17 * D[3][3])
			r17 = (r14 * r20)
			r10 = (r1 * r6)
			r13 = (r11 * r8)
			K[30] = (r3 * D[3][2])
			r3 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r16 = (r6 * r14)
			r15 = (r1 * r20)
			r23 = (0.0 - r10)
			K[28] = fma(r7, r17, r23)
			K[22] = (r18 * r20)
			K[23] = (r13 * D[3][4])
			K[25] = (r18 * r6)
			K[26] = fma(r7, r16, r15)
			K[11] = fma(r7, r15, r16)
			K[29] = (r18 * r14)
			r14 = (0.0 - r17)
			K[8] = fma(r7, r10, r14)
			K[18] = (r18 * r1)
			K[14] = (0.0 - r7)
			r7 = (r3 * D[4][1])
			r1 = (r3 * D[6][1])
			r18 = (r3 * D[5][1])
			r3 = fma(r8, D[4][2], r7)
			r7 = fma(r8, D[6][2], r1)
			r1 = fma(r8, D[5][2], r18)
			r18 = fma(r11, D[4][3], r3)
			r3 = fma(r11, D[5][3], r1)
			K[16] = (r18 + D[4][4])
			r18 = fma(r11, D[6][3], r7)
			K[17] = (r3 + D[5][4])
			K[15] = (r18 + D[6][4])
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
			r6 = fma(0.5, 0.40000000596046448, r5)
			r5 = (K[10] * r8)
			r8 = (K[30] * r6)
			r6 = (r5 * K[28])
			r9 = (K[23] * r7)
			r7 = (r5 * K[26])
			r10 = fma(r8, K[22], r6)
			r6 = (r5 * K[29])
			r11 = (0.0 * r5)
			r5 = fma(r8, K[25], r7)
			r7 = fma(K[11], r9, r10)
			r10 = fma(r8, K[14], r6)
			r6 = fma(K[8], r9, r5)
			r5 = (0.0 + r7)
			r7 = fma(0.0, r8, r11)
			r8 = fma(K[18], r9, r10)
			r10 = (0.0 + r6)
			r6 = (r5 * K[21])
			r11 = (r5 * K[24])
			r12 = fma(0.0, r9, r7)
			r7 = fma(r10, K[13], r6)
			r6 = (0.0 + r8)
			r8 = (r5 * K[12])
			r5 = fma(r10, K[19], r11)
			r11 = (r12 + 1.0)
			r12 = fma(r6, K[20], r7)
			r7 = fma(r10, K[27], r8)
			r10 = fma(r6, K[9], r5)
			r5 = fma(K[16], r11, r12)
			r12 = fma(r6, K[7], r7)
			r6 = fma(K[17], r11, r10)
			r10 = (r5 * W[0][1])
			r7 = (r5 * W[1][1])
			r8 = fma(K[15], r11, r12)
			r11 = (r5 * W[2][1])
			r12 = (r5 * W[9][1])
			r9 = fma(r6, W[0][2], r10)
			r10 = fma(r6, W[1][2], r7)
			r7 = (r5 * W[3][1])
			r13 = fma(r6, W[2][2], r11)
			r11 = fma(r6, W[9][2], r12)
			r12 = fma(r8, W[0][3], r9)
			r9 = fma(r8, W[1][3], r10)
			r10 = fma(r6, W[3][2], r7)
			r7 = fma(r8, W[2][3], r13)
			r13 = fma(r8, W[9][3], r11)
			r11 = (r12 + W[0][4])
			r12 = (r9 + W[1][4])
			r9 = fma(r8, W[3][3], r10)
			r10 = (r7 + W[2][4])
			r7 = (r11 * W[7][1])
			r14 = (r11 * W[6][1])
			r11 = (r9 + W[3][4])
			r9 = (r10 + 0.5)
			r10 = fma(r12, W[7][2], r7)
			r7 = fma(r12, W[6][2], r14)
			r12 = (r5 * W[11][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r9, W[7][3], r10)
			r10 = fma(r9, W[6][3], r7)
			r7 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[8][2], r14)
			r6 = fma(r11, W[7][4], r5)
			r5 = fma(r11, W[6][4], r10)
			r11 = (1.0 / r6)
			r6 = fma(r8, W[11][3], r7)
			r7 = fma(r8, W[8][3], r12)
			r12 = (r6 + W[11][4])
			r6 = (r13 + W[9][4])
			r13 = (r5 * r11)
			r5 = (r7 + W[8][4])
			r7 = (r13 * r12)
			r3 = r5
			r4 = r6
			r1 = r7
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

