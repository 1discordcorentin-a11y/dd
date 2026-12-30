-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_muzzle__muzzle_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[10][2], D[10][2], r2)
			r2 = A.RandomAttr[1]
			r8 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r9)
			r10 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r10)
			r11 = (r8 > 0.0)
			r12 = (r7 > 0.0)
			r7 = (r6 > 0.0)
			r6 = r8
			if r11 then
				r8 = rsq(r5)
				r5 = r8
			else
				r5 = 0
			end
			r8 = mn(0.0, r2)
			r13 = r5
			if r12 then
				r5 = rsq(r9)
				r9 = r5
			else
				r9 = 0
			end
			r5 = r9
			if (not r11) then
				r13 = 0
			end
			K[17] = r13
			if r7 then
				r14 = rsq(r10)
				r6 = r14
			end
			r14 = (r8 + (-0.0))
			r8 = clamp(r14, 0.0, 1.0)
			r14 = r6
			if r11 then
				r10 = (r13 * D[8][1])
				r15 = r10
			else
				r15 = 0
			end
			K[29] = r15
			if r11 then
				r15 = (r13 * D[9][1])
				K[8] = r15
			else
				K[8] = 0
			end
			if r12 then
				r15 = (r9 * D[8][2])
				r10 = r15
			else
				r10 = 0
			end
			K[23] = r10
			if r12 then
				r10 = (r9 * D[9][2])
				r15 = r10
			else
				r15 = 0
			end
			K[27] = r15
			if r11 then
				r15 = (r13 * D[10][1])
				K[17] = r15
			end
			r15 = (r8 + r4)
			if r12 then
				r8 = (r9 * D[10][2])
				r5 = r8
			end
			K[24] = r5
			if (not r11) then
				K[29] = 0
			end
			if (not r12) then
				K[24] = 0
			end
			if (not r12) then
				K[27] = 0
			end
			if (not r12) then
				K[23] = 0
			end
			if r7 then
				r12 = (r6 * D[8][3])
				r11 = r12
			else
				r11 = 0
			end
			K[25] = r11
			if r7 then
				r11 = (r6 * D[9][3])
				r12 = r11
			else
				r12 = 0
			end
			K[22] = r12
			if r7 then
				r12 = (r6 * D[10][3])
				r14 = r12
			end
			K[18] = r14
			if (not r7) then
				K[18] = 0
			end
			if (not r7) then
				K[22] = 0
			end
			if (not r7) then
				K[25] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = A.RandomAttr[3]
			r14 = A.RandomAttr[2]
			r12 = (r2 * 2.0)
			r6 = floor(r12)
			r12 = (r14 * 2.0)
			r11 = floor(r12)
			r12 = (r7 * 2.0)
			r5 = floor(r12)
			r12 = (r6 < 0.0)
			r8 = (r12 and 1.0 or 0.0)
			r12 = (r6 > 0.0)
			r6 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.17000000178813934))
			r9 = (r3 + 0)
			r4 = (0.0 - r8)
			r8 = (r4 + r6)
			r6 = (r3 + (-0.40000000596046448))
			r4 = (r11 < 0.0)
			r13 = (r4 and 1.0 or 0.0)
			r4 = fma(r12, 0.61260875336952492, 1.20455002784729)
			r10 = (r11 > 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = fma(r9, 1.2032354452690437, 1)
			r16 = (r5 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(r9, 1.2032354452690437, 1)
			r18 = (r5 > 0.0)
			r5 = (r18 and 1.0 or 0.0)
			r18 = fma(r9, 1.2032354452690437, 1)
			r9 = fma(0.25758326309505369, r6, 1.3454500436782837)
			r19 = fma(0.25758326309505369, r6, 1.3454500436782837)
			r20 = fma(0.25758326309505369, r6, 1.3454500436782837)
			r6 = (0.0 - r17)
			r17 = (r6 + r5)
			r6 = fma(r12, 0.61260875336952492, 1.20455002784729)
			r5 = (r2 + r14)
			r21 = (0.0 - r13)
			r13 = (r21 + r11)
			r21 = (r14 + r7)
			r11 = (r2 + r7)
			r22 = fma(r12, 0.61260875336952492, 1.20455002784729)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = (r3 >= 0)
			r23 = (r5 and 1.0 or 0.0)
			r5 = fma(r21, 0.5, (-0.5))
			r21 = fma(r11, 0.5, (-0.5))
			r11 = (r12 * 0)
			r12 = (r5 * 0)
			r5 = (r21 * 0)
			r21 = fma(r11, 2.0, 0)
			r11 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (r3 >= 0.17000000178813934)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r23, (-1), 1)
			r28 = fma(r23, (-1), 1)
			r29 = fma(r23, (-1), 1)
			r30 = (r3 >= 0.40000000596046448)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (r13 * 0)
			r13 = (0.0 - r27)
			r32 = fma(r23, r13, r23)
			r23 = (r3 >= 1)
			r3 = (r23 and 1.0 or 0.0)
			r23 = fma(r12, 2.0, 0)
			r12 = (0.0 - r31)
			r13 = fma(r27, r12, r27)
			r27 = (r17 * 0)
			r17 = (r8 * 0)
			r8 = fma(r16, r32, r28)
			r28 = fma(r10, r32, r26)
			r10 = fma(r18, r32, r29)
			r29 = (0.0 - r3)
			r32 = fma(r31, r29, r31)
			r31 = A.ScaleAttr[3]
			r29 = (r23 * r27)
			r18 = fma(r5, 2.0, 0)
			r5 = fma(r4, r13, r8)
			r4 = fma(r6, r13, r28)
			r28 = (r21 * r30)
			r6 = fma(r22, r13, r10)
			r22 = fma(r19, r32, r5)
			r19 = A.ScaleAttr[2]
			r5 = (r30 * r11)
			r30 = (r17 * r25)
			r10 = (r27 * r24)
			r27 = fma(r28, (-2.0), r21)
			r28 = fma(r20, r32, r6)
			r6 = fma(r29, (-2.0), r23)
			r23 = fma(r5, (-2.0), r11)
			r11 = fma(r30, (-2.0), r25)
			r25 = fma(r10, (-2.0), r24)
			r10 = (r18 * r17)
			r17 = (r2 + (-0.5))
			r2 = (r7 + (-0.5))
			r7 = (r14 + (-0.5))
			r14 = fma(r9, r32, r4)
			r32 = fma(r10, (-2.0), r18)
			r18 = fma(r17, 0.17453292012214661, r23)
			r23 = fma(r2, 0, r11)
			r11 = A.ScaleAttr[4]
			r2 = fma(r7, 6.2831854820251465, r25)
			r25 = fma(r3, 1.5, r22)
			r22 = (r1 + D[2][4])
			r7 = fma(r3, 1.5, r28)
			r28 = fma(r3, 1.5, r14)
			r14 = fma(r32, r1, r23)
			r32 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r17 = fma(r27, r1, r18)
			r18 = fma(r6, r1, r2)
			r2 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r27 = (r25 * r19)
			r19 = (r15 * r28)
			r28 = cos(r14)
			r15 = sin(r14)
			r14 = cos(r17)
			r25 = sin(r17)
			K[28] = (r27 * D[3][3])
			r27 = cos(r18)
			r17 = sin(r18)
			r18 = (r7 * r31)
			K[21] = (r19 * D[3][2])
			r19 = ((-1/0) * r22)
			r31 = exp2(r19)
			r19 = fma((-0), r31, 0)
			r31 = (0.0 - r19)
			r19 = (r31 + r22)
			r31 = (r19 * 1)
			r19 = (r31 * 0)
			r31 = (r19 * 0)
			r7 = (r19 * (-1))
			r10 = (r19 * 0)
			r19 = ((-1/0) * r22)
			r22 = exp2(r19)
			r19 = fma(r22, (-1), 1)
			r22 = fma(r19, r32, r31)
			K[11] = (r28 * r14)
			r31 = (r14 * r27)
			r32 = (r25 * r17)
			K[9] = (r18 * D[3][4])
			K[10] = (0.0 - r15)
			K[15] = (r28 * r27)
			r18 = (r14 * r17)
			r14 = fma(r19, r23, r7)
			r7 = (r25 * r27)
			K[12] = (r28 * r17)
			K[13] = fma(r15, r31, r32)
			K[14] = (r28 * r25)
			r25 = fma(r19, r3, r10)
			r19 = (0.0 - r7)
			K[30] = fma(r15, r18, r19)
			r19 = (0.0 - r18)
			K[20] = fma(r15, r7, r19)
			r19 = fma(r22, r11, r2)
			r22 = fma(r14, r11, r6)
			K[26] = fma(r15, r32, r31)
			r31 = (r19 * D[4][1])
			r15 = (r19 * D[6][1])
			r32 = fma(r25, r11, r1)
			r1 = (r19 * D[5][1])
			r19 = fma(r22, D[4][2], r31)
			r31 = fma(r22, D[5][2], r1)
			r1 = fma(r32, D[4][3], r19)
			r19 = fma(r22, D[6][2], r15)
			r15 = fma(r32, D[5][3], r31)
			K[19] = (r1 + D[4][4])
			r1 = fma(r32, D[6][3], r19)
			K[16] = (r15 + D[5][4])
			K[7] = (r1 + D[6][4])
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[28] * r8)
			r8 = (K[21] * r6)
			r6 = (r5 * K[10])
			r9 = (r5 * K[11])
			r10 = (K[9] * r7)
			r7 = fma(r8, K[15], r6)
			r6 = fma(r8, K[13], r9)
			r9 = (r5 * K[14])
			r11 = fma(K[12], r10, r7)
			r7 = fma(K[30], r10, r6)
			r6 = fma(r8, K[20], r9)
			r9 = (0.0 * r5)
			r5 = (0.0 + r11)
			r11 = fma(K[26], r10, r6)
			r6 = (0.0 + r7)
			r7 = (r5 * K[29])
			r12 = fma(0.0, r8, r9)
			r9 = (r5 * K[8])
			r8 = (0.0 + r11)
			r11 = fma(r6, K[23], r7)
			r7 = fma(0.0, r10, r12)
			r10 = (r5 * K[17])
			r5 = fma(r6, K[27], r9)
			r9 = fma(r8, K[25], r11)
			r11 = (r7 + 1.0)
			r7 = fma(r6, K[24], r10)
			r10 = fma(r8, K[22], r5)
			r5 = fma(K[19], r11, r9)
			r9 = fma(r8, K[18], r7)
			r8 = fma(K[16], r11, r10)
			r10 = (r5 * W[0][1])
			r7 = (r5 * W[1][1])
			r6 = fma(K[7], r11, r9)
			r9 = (r5 * W[2][1])
			r11 = fma(r8, W[0][2], r10)
			r10 = fma(r8, W[1][2], r7)
			r7 = (r5 * W[3][1])
			r12 = (r5 * W[9][1])
			r13 = (r5 * W[8][1])
			r14 = fma(r8, W[2][2], r9)
			r9 = fma(r6, W[0][3], r11)
			r11 = fma(r6, W[1][3], r10)
			r10 = fma(r8, W[3][2], r7)
			r7 = fma(r8, W[9][2], r12)
			r12 = fma(r6, W[2][3], r14)
			r14 = (r9 + W[0][4])
			r9 = (r11 + W[1][4])
			r11 = fma(r6, W[3][3], r10)
			r10 = fma(r6, W[9][3], r7)
			r7 = (r12 + W[2][4])
			r12 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r11 + W[3][4])
			r11 = (r10 + W[9][4])
			r10 = (r7 + (-0.10000000149011612))
			r4 = r11
			r11 = fma(r9, W[7][2], r12)
			r12 = fma(r9, W[6][2], r15)
			r15 = (r5 * W[11][1])
			r5 = fma(r10, W[7][3], r11)
			r11 = fma(r10, W[6][3], r12)
			r10 = fma(r8, W[11][2], r15)
			r15 = fma(r8, W[8][2], r13)
			r8 = fma(r14, W[7][4], r5)
			r5 = fma(r14, W[6][4], r11)
			r14 = (1.0 / r8)
			r8 = fma(r6, W[11][3], r10)
			r10 = fma(r6, W[8][3], r15)
			r15 = (r8 + W[11][4])
			r8 = (r10 + W[8][4])
			r3 = r15
			r10 = (r5 * r14)
			r2 = r8
			r8 = (r10 * r15)
			r1 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

