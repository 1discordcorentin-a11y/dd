-- oink.industries
-- lua source: lua/zarev/vp/za0555/ew0555_voice__red_main.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r5 = 0
			end
			K[30] = r5
			if (not r12) then
				r2 = 0
			end
			K[12] = r2
			if r9 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r13 * D[8][1])
				K[30] = r10
			end
			if r11 then
				r10 = (r13 * D[9][1])
				K[18] = r10
			else
				K[18] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r6 = r10
			else
				r6 = 0
			end
			K[9] = r6
			if r12 then
				r6 = (r2 * D[9][2])
				r10 = r6
			else
				r10 = 0
			end
			r6 = (r8 + r7)
			K[19] = r10
			if r11 then
				r11 = (r13 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[12] = r11
			end
			if (not r12) then
				K[19] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r5 = 0
			end
			K[16] = r5
			if r9 then
				r12 = (r5 * D[8][3])
				K[23] = r12
			else
				K[23] = 0
			end
			if r9 then
				r12 = (r5 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r5 * D[10][3])
				K[16] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r12 = (r9 * 2.0)
			r11 = floor(r12)
			r12 = (r5 * 2.0)
			r2 = floor(r12)
			r12 = (r4 * 2.0)
			r13 = floor(r12)
			r12 = (r3 + (-0.31000000238418579))
			r10 = (r3 + (-0.61000001430511475))
			r7 = (r3 + (-0.10000000149011612))
			r8 = (r3 + 0)
			r14 = fma(0.33333339956071378, r12, 0.89999997615814209)
			r15 = fma(r8, 2.4000000596046438, 0.50999999046325684)
			r16 = fma(r8, 2.4000000596046438, 0.50999999046325684)
			r17 = fma(r8, 2.4000000596046438, 0.50999999046325684)
			r8 = (r11 < 0.0)
			r18 = (r8 and 1.0 or 0.0)
			r8 = fma(0.33333339956071378, r12, 0.89999997615814209)
			r19 = (r11 > 0.0)
			r11 = (r19 and 1.0 or 0.0)
			r19 = fma(0.33333339956071378, r12, 0.89999997615814209)
			r12 = (r2 < 0.0)
			r20 = (r12 and 1.0 or 0.0)
			r12 = fma(0.10256400851337759, r10, 1)
			r21 = (r2 > 0.0)
			r2 = (r21 and 1.0 or 0.0)
			r21 = fma(0.10256400851337759, r10, 1)
			r22 = fma(0.10256400851337759, r10, 1)
			r10 = fma(0.71428559771200473, r7, 0.75)
			r23 = fma(0.71428559771200473, r7, 0.75)
			r24 = fma(0.71428559771200473, r7, 0.75)
			r7 = (0.0 - r18)
			r18 = (r7 + r11)
			r7 = (0.0 - r20)
			r20 = (r7 + r2)
			r7 = (r4 + r9)
			r2 = (r9 + r5)
			r11 = (r13 < 0.0)
			r25 = (r11 and 1.0 or 0.0)
			r11 = (r13 > 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = fma(r7, 0.5, (-0.5))
			r7 = fma(r2, 0.5, (-0.5))
			r2 = (r3 >= 0)
			r26 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r25)
			r25 = (r2 + r13)
			r13 = (r11 * 0)
			r11 = (r7 * 0)
			r7 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = (r4 + r5)
			r29 = (r3 >= 0.10000000149011612)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(r26, (-0.50999999046325684), 0.50999999046325684)
			r31 = fma(r26, (-0.50999999046325684), 0.50999999046325684)
			r32 = (r20 * 0)
			r20 = fma(r28, 0.5, (-0.5))
			r28 = fma(r26, (-0.50999999046325684), 0.50999999046325684)
			r33 = (0.0 - r30)
			r34 = fma(r26, r33, r26)
			r26 = fma(r11, 2.0, 0)
			r11 = fma(r13, 2.0, 0)
			r13 = (r18 * 0)
			r18 = (r25 * 0)
			r25 = fma(r16, r34, r31)
			r31 = (r26 * r32)
			r16 = fma(r15, r34, r29)
			r15 = (r3 >= 0.31000000238418579)
			r29 = (r15 and 1.0 or 0.0)
			r15 = (r11 * r13)
			r33 = (r20 * 0)
			r20 = fma(r17, r34, r28)
			r17 = fma(r31, (-2.0), r26)
			r31 = (r18 * r27)
			r26 = (0.0 - r29)
			r34 = fma(r30, r26, r30)
			r26 = (r13 * r7)
			r13 = (r3 >= 0.61000001430511475)
			r30 = (r13 and 1.0 or 0.0)
			r13 = fma(r15, (-2.0), r11)
			r15 = fma(r31, (-2.0), r27)
			r31 = fma(r33, 2.0, 0)
			r33 = (0.0 - r30)
			r27 = fma(r29, r33, r29)
			r29 = A.ScaleAttr[2]
			r33 = fma(r24, r34, r20)
			r20 = fma(r26, (-2.0), r7)
			r26 = A.ScaleAttr[3]
			r7 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = fma(r10, r34, r16)
			r16 = fma(r23, r34, r25)
			r34 = (r32 * r2)
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = fma(r19, r27, r33)
			r19 = (r31 * r18)
			r18 = fma(r7, 0, r20)
			r7 = fma(r4, 6.2831854820251465, r15)
			r15 = fma(r14, r27, r5)
			r14 = fma(r8, r27, r16)
			r8 = (0.0 - r3)
			r27 = fma(r30, r8, r30)
			r8 = fma(r34, (-2.0), r2)
			r2 = fma(r19, (-2.0), r31)
			r19 = (r9 + (-0.5))
			r9 = fma(r22, r27, r32)
			r32 = fma(r12, r27, r15)
			r15 = fma(r13, r1, r18)
			r13 = fma(r2, r1, r7)
			r7 = fma(r19, 0, r8)
			r19 = fma(r21, r27, r14)
			r21 = fma(r3, 1.0399999618530273, r9)
			r9 = fma(r3, 1.0399999618530273, r32)
			r32 = A.ScaleAttr[4]
			r14 = (r1 + D[2][4])
			r27 = fma(r17, r1, r7)
			r7 = fma(r3, 1.0399999618530273, r19)
			r19 = (r21 * r26)
			r26 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r17 = sin(r13)
			r1 = cos(r13)
			r13 = sin(r15)
			r8 = (r7 * r29)
			r29 = cos(r15)
			r15 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			K[14] = (r19 * D[3][4])
			K[13] = sin(r27)
			r19 = (r6 * r9)
			r9 = cos(r27)
			K[25] = (r19 * D[3][2])
			r19 = (r1 * r13)
			r27 = (r17 * r29)
			r6 = (r17 * r13)
			r18 = (r29 * r1)
			r12 = (0.0 - r27)
			K[27] = fma(K[13], r19, r12)
			r12 = ((-0.4941091138712787) * r14)
			r22 = exp2(r12)
			r12 = fma((-2.9197903448828897), r22, 2.9197903448828897)
			r22 = (0.0 - r12)
			r12 = (r22 + r14)
			r22 = (r12 * 3.4482756069242506)
			r12 = (r22 * 0)
			r22 = (r12 * 0)
			r31 = (r12 * 0)
			r34 = (r12 * 1)
			r12 = ((-0.4941091138712787) * r14)
			r14 = exp2(r12)
			r12 = fma(r14, (-3.4482756069242506), 3.4482756069242506)
			K[28] = (r9 * r1)
			K[11] = (r8 * D[3][3])
			K[10] = fma(K[13], r6, r18)
			r8 = fma(K[13], r18, r6)
			K[15] = (r9 * r17)
			K[26] = (r9 * r13)
			r13 = fma(r12, r26, r22)
			r22 = fma(r12, r3, r34)
			r3 = (0.0 - r19)
			r19 = fma(K[13], r27, r3)
			K[17] = (0.0 - r8)
			r8 = fma(r12, r21, r31)
			r12 = fma(r13, r32, r15)
			r15 = (r9 * r29)
			K[22] = (0.0 - r19)
			r19 = fma(r8, r32, r7)
			r7 = (r12 * D[4][1])
			r8 = (r12 * D[6][1])
			r9 = fma(r22, r32, r2)
			K[29] = (0.0 - r15)
			r15 = (r12 * D[5][1])
			r12 = fma(r19, D[4][2], r7)
			r7 = fma(r19, D[5][2], r15)
			r15 = fma(r9, D[4][3], r12)
			r12 = fma(r19, D[6][2], r8)
			r19 = fma(r9, D[5][3], r7)
			K[20] = (r15 + D[4][4])
			r15 = fma(r9, D[6][3], r12)
			K[21] = (r19 + D[5][4])
			K[24] = (r15 + D[6][4])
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r7)
			r7 = (K[25] * r8)
			r8 = (r6 * K[27])
			r9 = (K[11] * r5)
			r5 = (r6 * K[10])
			r10 = fma(r7, K[28], r8)
			r8 = (r6 * K[26])
			r11 = fma(r7, K[15], r5)
			r5 = fma(r9, K[17], r10)
			r10 = (0.0 - r7)
			r12 = fma(K[13], r10, r8)
			r8 = fma(r9, K[22], r11)
			r11 = (0.0 + r5)
			r5 = (0.0 * r6)
			r6 = (0.0 + r8)
			r8 = (r11 * K[30])
			r10 = fma(0.0, r7, r5)
			r7 = fma(r9, K[29], r12)
			r12 = fma(r6, K[9], r8)
			r8 = (r11 * K[18])
			r5 = (0.0 - r9)
			r9 = fma(0.0, r5, r10)
			r10 = (0.0 + r7)
			r7 = (r11 * K[8])
			r11 = fma(r6, K[19], r8)
			r8 = fma(r10, K[23], r12)
			r12 = (r9 + 1.0)
			r9 = fma(r6, K[12], r7)
			r7 = fma(r10, K[7], r11)
			r11 = fma(K[20], r12, r8)
			r8 = fma(r10, K[16], r9)
			r10 = fma(K[21], r12, r7)
			r7 = (r11 * W[0][1])
			r9 = (r11 * W[1][1])
			r6 = fma(K[24], r12, r8)
			r8 = (r11 * W[2][1])
			r12 = (r11 * W[9][1])
			r5 = fma(r10, W[0][2], r7)
			r7 = fma(r10, W[1][2], r9)
			r9 = (r11 * W[3][1])
			r13 = fma(r10, W[2][2], r8)
			r8 = fma(r10, W[9][2], r12)
			r12 = fma(r6, W[0][3], r5)
			r5 = fma(r6, W[1][3], r7)
			r7 = fma(r10, W[3][2], r9)
			r9 = fma(r6, W[2][3], r13)
			r13 = fma(r6, W[9][3], r8)
			r8 = (r12 + W[0][4])
			r12 = (r5 + W[1][4])
			r5 = fma(r6, W[3][3], r7)
			r7 = (r9 + W[2][4])
			r9 = (r13 + W[9][4])
			r13 = (r8 * W[7][1])
			r14 = (r8 * W[6][1])
			r8 = (r5 + W[3][4])
			r5 = (r7 + 0.10000000149011612)
			r7 = fma(r12, W[7][2], r13)
			r13 = fma(r12, W[6][2], r14)
			r12 = (r11 * W[8][1])
			r14 = fma(r5, W[7][3], r7)
			r7 = (r11 * W[11][1])
			r11 = fma(r5, W[6][3], r13)
			r13 = fma(r10, W[8][2], r12)
			r12 = fma(r8, W[7][4], r14)
			r14 = fma(r10, W[11][2], r7)
			r7 = (1.0 / r12)
			r12 = fma(r8, W[6][4], r11)
			r11 = fma(r6, W[8][3], r13)
			r13 = fma(r6, W[11][3], r14)
			r14 = (r11 + W[8][4])
			r11 = (r13 + W[11][4])
			r13 = (r12 * r7)
			r7 = (r13 * r11)
			r3 = r14
			r4 = r9
			r1 = r7
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

