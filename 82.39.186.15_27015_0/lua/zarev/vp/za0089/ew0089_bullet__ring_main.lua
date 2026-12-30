-- oink.industries
-- lua source: lua/zarev/vp/za0089/ew0089_bullet__ring_main.lua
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[12] = r5
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[20] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[21] = r10
			else
				K[21] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[16] = r10
			else
				K[16] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[18] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[12] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[20] = r11
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[8] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[14] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[11] = r12
			else
				K[11] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[14] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r3 + 0)
			r11 = (r4 + r9)
			r2 = (r9 + r6)
			r5 = (r4 + r6)
			r10 = fma(r11, 0.5, (-0.5))
			r11 = fma(r2, 0.5, (-0.5))
			r2 = fma(r5, 0.5, (-0.5))
			r5 = (r4 * 2.0)
			r7 = (r9 * 2.0)
			r8 = floor(r5)
			r5 = (r6 * 2.0)
			r14 = floor(r7)
			r7 = floor(r5)
			r5 = (r11 * 0)
			r11 = (r8 > 0.0)
			r15 = (r11 and 1.0 or 0.0)
			r11 = (r8 < 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = (r14 > 0.0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (r14 < 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (r7 > 0.0)
			r17 = (r11 and 1.0 or 0.0)
			r11 = fma(r12, 0, 1)
			r18 = (r7 < 0.0)
			r7 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r8)
			r8 = (r15 + r18)
			r15 = (0.0 - r14)
			r14 = (r16 + r15)
			r15 = fma(r12, 0.20000004768371582, 0.89999997615814209)
			r16 = fma(r12, 0.20000004768371582, 0.89999997615814209)
			r12 = (0.0 - r7)
			r7 = (r17 + r12)
			r12 = (r3 >= 0)
			r17 = (r12 and 1.0 or 0.0)
			r12 = (r14 * 0)
			r14 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			r20 = (r2 * 0)
			r2 = (r8 * 0)
			r8 = fma(r17, (-1), 1)
			r21 = (r10 * 0)
			r10 = (0.0 - r3)
			r22 = fma(r17, r10, r17)
			r10 = fma(r17, (-0.89999997615814209), 0.89999997615814209)
			r23 = fma(r17, (-0.89999997615814209), 0.89999997615814209)
			r17 = fma(r21, 2.0, 0)
			r21 = fma(r5, 2.0, 0)
			r5 = fma(r15, r22, r10)
			r10 = (r7 * 0)
			r7 = A.ScaleAttr[3]
			r15 = fma(r20, 2.0, 0)
			r20 = fma(r16, r22, r23)
			r23 = (r17 * r12)
			r16 = (r6 + (-0.5))
			r6 = fma(r11, r22, r8)
			r11 = fma(r3, 1.1000000238418579, r5)
			r5 = fma(r3, 1.1000000238418579, r20)
			r20 = (r12 * r14)
			r12 = (r2 * r19)
			r22 = (r15 * r2)
			r2 = fma(r23, (-2.0), r17)
			r23 = (r13 * r11)
			r11 = fma(r20, (-2.0), r14)
			r20 = (r21 * r10)
			r14 = (r10 * r18)
			r10 = fma(r12, (-2.0), r19)
			r12 = (r4 + (-0.5))
			r4 = fma(r22, (-2.0), r15)
			r22 = fma(r20, (-2.0), r21)
			r20 = fma(r14, (-2.0), r18)
			r18 = A.ScaleAttr[2]
			r14 = (r9 + (-0.5))
			r9 = fma(r16, 0, r10)
			r16 = fma(r12, 0, r11)
			r11 = (r5 * r7)
			r5 = fma(r3, 1, r6)
			r3 = fma(r14, 6.2831854820251465, r20)
			r20 = fma(r4, r1, r9)
			r4 = fma(r2, r1, r16)
			r16 = A.ScaleAttr[4]
			r2 = (r1 + D[2][4])
			K[28] = (r11 * D[3][4])
			r11 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r6 = fma(r22, r1, r3)
			K[27] = (r23 * D[3][2])
			r23 = sin(r20)
			r22 = cos(r20)
			r20 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r7 = sin(r4)
			r12 = cos(r4)
			K[26] = sin(r6)
			r4 = (r5 * r18)
			r18 = cos(r6)
			K[10] = (r4 * D[3][3])
			r4 = (r22 * r7)
			r6 = (r23 * r12)
			r5 = (r23 * r7)
			r10 = (r22 * r12)
			K[25] = (r22 * r18)
			r22 = (0.0 - r6)
			K[19] = fma(K[26], r4, r22)
			K[17] = fma(K[26], r5, r10)
			r22 = (r2 * (-0.014499555797527194))
			r21 = exp2(r22)
			r22 = fma(r21, (-99.499256401085219), 99.499256401085219)
			r21 = (0.0 - r22)
			r22 = (r2 + r21)
			r21 = (r22 * 100.00009536752259)
			r22 = (r21 * 0)
			r21 = (r22 * 0)
			r15 = (r22 * (-1))
			r19 = (r22 * 0)
			r22 = (r2 * (-0.014499555797527194))
			r2 = exp2(r22)
			r22 = fma(r2, (-100.00009536752259), 100.00009536752259)
			r2 = fma(K[26], r10, r5)
			K[29] = (r23 * r18)
			r23 = fma(r22, r20, r21)
			K[23] = (r7 * r18)
			r7 = fma(r22, r3, r15)
			r3 = (0.0 - r4)
			r4 = fma(K[26], r6, r3)
			K[9] = (0.0 - r2)
			r2 = fma(r23, r16, r11)
			r23 = fma(r22, r1, r19)
			r19 = fma(r7, r16, r9)
			K[24] = (0.0 - r4)
			r4 = (r12 * r18)
			r18 = (r2 * D[4][1])
			r12 = (r2 * D[6][1])
			r7 = fma(r23, r16, r14)
			K[30] = (0.0 - r4)
			r4 = (r2 * D[5][1])
			r2 = fma(r19, D[4][2], r18)
			r18 = fma(r19, D[6][2], r12)
			r12 = fma(r19, D[5][2], r4)
			r19 = fma(r7, D[4][3], r2)
			r2 = fma(r7, D[5][3], r12)
			K[15] = (r19 + D[4][4])
			r19 = fma(r7, D[6][3], r18)
			K[13] = (r2 + D[5][4])
			K[22] = (r19 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 1, r6)
			r6 = (K[28] * r7)
			r7 = (K[27] * r8)
			r8 = (r6 * K[19])
			r9 = fma(r7, K[25], r8)
			r8 = (K[17] * r6)
			r10 = (K[10] * r5)
			r5 = fma(r7, K[29], r8)
			r8 = fma(r10, K[9], r9)
			r9 = (r6 * K[23])
			r11 = (0.0 * r6)
			r6 = fma(r10, K[24], r5)
			r5 = (0.0 + r8)
			r8 = (0.0 - r7)
			r12 = fma(K[26], r8, r9)
			r9 = fma(0.0, r7, r11)
			r7 = (0.0 + r6)
			r6 = (r5 * K[21])
			r11 = fma(r10, K[30], r12)
			r12 = (r5 * K[16])
			r8 = fma(r7, K[8], r6)
			r6 = (0.0 + r11)
			r11 = (0.0 - r10)
			r10 = fma(0.0, r11, r9)
			r11 = (r5 * K[12])
			r5 = fma(r7, K[18], r12)
			r12 = fma(r6, K[11], r8)
			r8 = (r10 + 1.0)
			r10 = fma(r7, K[20], r11)
			r7 = fma(r6, K[7], r5)
			r5 = fma(K[15], r8, r12)
			r12 = fma(r6, K[14], r10)
			r6 = fma(K[13], r8, r7)
			r7 = (r5 * W[0][1])
			r10 = (r5 * W[1][1])
			r11 = fma(K[22], r8, r12)
			r8 = (r5 * W[2][1])
			r12 = (r5 * W[9][1])
			r9 = fma(r6, W[0][2], r7)
			r7 = fma(r6, W[1][2], r10)
			r10 = (r5 * W[3][1])
			r13 = fma(r6, W[2][2], r8)
			r8 = fma(r6, W[9][2], r12)
			r12 = fma(r11, W[0][3], r9)
			r9 = fma(r11, W[1][3], r7)
			r7 = fma(r6, W[3][2], r10)
			r10 = fma(r11, W[2][3], r13)
			r13 = fma(r11, W[9][3], r8)
			r8 = (r12 + W[0][4])
			r12 = (r9 + W[1][4])
			r9 = fma(r11, W[3][3], r7)
			r7 = (r10 + W[2][4])
			r10 = (r13 + W[9][4])
			r13 = (r8 * W[7][1])
			r14 = (r8 * W[6][1])
			r8 = (r9 + W[3][4])
			r9 = (r7 + 0)
			r7 = fma(r12, W[7][2], r13)
			r13 = fma(r12, W[6][2], r14)
			r12 = (r5 * W[11][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r9, W[7][3], r7)
			r7 = fma(r9, W[6][3], r13)
			r9 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[8][2], r14)
			r14 = fma(r8, W[7][4], r5)
			r5 = fma(r8, W[6][4], r7)
			r8 = (1.0 / r14)
			r14 = fma(r11, W[11][3], r9)
			r9 = fma(r11, W[8][3], r12)
			r11 = (r14 + W[11][4])
			r14 = (r9 + W[8][4])
			r9 = (r5 * r8)
			r5 = (r9 * r11)
			r3 = r14
			r4 = r10
			r1 = r5
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

