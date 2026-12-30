-- oink.industries
-- lua source: lua/zarev/vp/za0583/ew0583_bullet_up__smoke_chibi.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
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
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 + r5)
			r8 = (r5 + r2)
			r9 = (r4 + r2)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r11 = floor(r9)
			r9 = (r11 > 0.0)
			r12 = (r9 and 1.0 or 0.0)
			r9 = (r11 < 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r11)
			r11 = (r12 + r9)
			r12 = (r5 * 2.0)
			r9 = floor(r12)
			r12 = (r2 * 2.0)
			r13 = floor(r12)
			r12 = (r3 + (-0.12999999523162842))
			r14 = (r7 * 0)
			r7 = (r3 + 0)
			r15 = (r13 > 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(0.56097562039345172, r12, 0.76999998092651367)
			r17 = (r13 < 0.0)
			r13 = (r17 and 1.0 or 0.0)
			r17 = fma(0.56097562039345172, r12, 0.76999998092651367)
			r18 = fma(0.56097562039345172, r12, 0.76999998092651367)
			r12 = fma(r7, 1.6153845095775496, 0.56000000238418579)
			r19 = fma(r7, 1.6153845095775496, 0.56000000238418579)
			r20 = fma(r7, 1.6153845095775496, 0.56000000238418579)
			r7 = (r3 + (-0.54000002145767212))
			r21 = (r9 > 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r3 + (-0.82999998331069946))
			r23 = (r9 < 0.0)
			r9 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r13)
			r13 = (r16 + r23)
			r16 = (r10 * 0)
			r10 = fma((-1.1724138568896401), r7, 1)
			r23 = fma((-1.1724138568896401), r7, 1)
			r24 = fma((-1.1724138568896401), r7, 1)
			r7 = fma(r21, (-3.8823527143076029), 0.6600000262260437)
			r25 = fma(r21, (-3.8823527143076029), 0.6600000262260437)
			r26 = fma(r21, (-3.8823527143076029), 0.6600000262260437)
			r21 = (r8 * 0)
			r8 = (0.0 - r9)
			r9 = (r22 + r8)
			r8 = fma(r14, 2.0, 0.034906584769487381)
			r14 = fma(r16, 2.0, 0.034906584769487381)
			r16 = fma(r21, 2.0, 0.034906584769487381)
			r21 = (r3 >= 0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 0.12999999523162842)
			r27 = (r21 and 1.0 or 0.0)
			r21 = fma(r22, (-0.56000000238418579), 0.56000000238418579)
			r28 = (0.0 - r22)
			r29 = fma(r27, r28, r22)
			r28 = fma(r22, (-0.56000000238418579), 0.56000000238418579)
			r30 = (r1 * (-0.029146317580716615))
			r31 = fma(r22, (-0.56000000238418579), 0.56000000238418579)
			r22 = fma(r19, r29, r21)
			r19 = fma(r12, r29, r28)
			r12 = exp2(r30)
			r30 = fma(r20, r29, r31)
			r31 = (r3 >= 0.54000002145767212)
			r29 = (r31 and 1.0 or 0.0)
			r31 = (r9 * 0)
			r9 = (r11 * 1)
			r11 = (0.0 - r29)
			r20 = fma(r27, r11, r27)
			r27 = (r3 >= 0.82999998331069946)
			r11 = (r27 and 1.0 or 0.0)
			r27 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r32 = fma(r15, r20, r19)
			r19 = fma(r17, r20, r22)
			r22 = fma(r18, r20, r30)
			r30 = (r13 * 1)
			r13 = fma(r12, (-50.000047683761295), 50.000047683761295)
			r12 = (0.0 - r11)
			r20 = fma(r29, r12, r29)
			r12 = fma(r10, r20, r32)
			r10 = fma(r23, r20, r19)
			r23 = fma(r24, r20, r22)
			r24 = (r14 * r31)
			r20 = (r8 * r30)
			r22 = (r31 * r27)
			r31 = (r16 * r9)
			r19 = fma(r24, (-2.0), r14)
			r24 = fma(r20, (-2.0), r8)
			r8 = fma(r22, (-2.0), r27)
			r22 = (r9 * r21)
			r9 = fma(r31, (-2.0), r16)
			r16 = (r30 * r28)
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = fma(r22, (-2.0), r21)
			r22 = (r1 + D[2][4])
			r1 = fma(r16, (-2.0), r28)
			r28 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r31 = (0.0 - r3)
			r27 = fma(r11, r31, r11)
			r31 = fma(r7, r27, r12)
			r7 = fma(r26, r27, r23)
			r26 = fma(r25, r27, r10)
			r27 = (r2 + (-0.5))
			r2 = (r22 * (-0.20091268601874812))
			r10 = exp2(r2)
			r2 = fma(r10, (-7.1807064481004215), 7.1807064481004215)
			r10 = (0.0 - r2)
			r2 = (r22 + r10)
			r10 = (r2 * 7.692307974459867)
			r2 = (r10 * 0)
			r10 = (r2 * 0)
			r25 = (r2 * (-1))
			r23 = (r2 * 0)
			r2 = (r22 * (-0.20091268601874812))
			r22 = exp2(r2)
			r2 = fma(r22, (-7.692307974459867), 7.692307974459867)
			r22 = (r4 + (-0.5))
			r4 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r20 = fma(r27, 6.2831854820251465, r30)
			r27 = A.ScaleAttr[4]
			r30 = fma(r22, 6.2831854820251465, r8)
			r8 = (r5 + (-0.5))
			r5 = A.ScaleAttr[2]
			r22 = fma(r2, r28, r10)
			r28 = A.ScaleAttr[3]
			r10 = fma(r8, 6.2831854820251465, r1)
			r1 = fma(r9, r13, r20)
			r9 = fma(r19, r13, r30)
			r30 = fma(r2, r16, r25)
			r16 = fma(r2, r21, r23)
			r21 = fma(r24, r13, r10)
			r13 = fma(r22, r27, r4)
			r4 = fma(r30, r27, r12)
			r12 = fma(r16, r27, r11)
			r11 = fma(r3, 0, r31)
			r31 = fma(r3, 0, r26)
			r26 = fma(r3, 0, r7)
			r3 = (r31 * r5)
			r31 = (r6 * r11)
			r11 = (r26 * r28)
			r28 = cos(r1)
			r26 = cos(r9)
			r6 = sin(r9)
			r9 = sin(r21)
			r5 = cos(r21)
			K[19] = (r31 * D[3][2])
			K[11] = (r3 * D[3][3])
			r3 = (r13 * D[6][1])
			r31 = (r13 * D[4][1])
			r21 = (r13 * D[5][1])
			K[17] = sin(r1)
			r1 = fma(r4, D[6][2], r3)
			r3 = fma(r4, D[4][2], r31)
			r31 = fma(r4, D[5][2], r21)
			K[8] = (r11 * D[3][4])
			r11 = (r26 * r5)
			r21 = (r9 * r6)
			K[20] = fma(K[17], r21, r11)
			r4 = fma(r12, D[4][3], r3)
			K[13] = fma(K[17], r11, r21)
			r11 = (r26 * r9)
			r21 = (r5 * r6)
			K[15] = (r28 * r26)
			r26 = fma(r12, D[6][3], r1)
			r1 = fma(r12, D[5][3], r31)
			r12 = (0.0 - r21)
			K[12] = fma(K[17], r11, r12)
			r12 = (0.0 - r11)
			K[18] = fma(K[17], r21, r12)
			K[9] = (r28 * r6)
			K[16] = (r28 * r5)
			K[21] = (r28 * r9)
			K[10] = (r4 + D[4][4])
			K[14] = (r1 + D[5][4])
			K[7] = (r26 + D[6][4])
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
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[19] * r6)
			r6 = (K[11] * r8)
			r8 = (K[8] * r7)
			r7 = (0.0 - r6)
			r9 = (K[17] * r7)
			r7 = (K[15] * r6)
			r10 = (K[9] * r6)
			r6 = fma(K[16], r5, r9)
			r9 = fma(K[13], r5, r7)
			r7 = fma(K[18], r5, r10)
			r10 = fma(K[12], r8, r9)
			r9 = fma(K[21], r8, r6)
			r6 = fma(K[20], r8, r7)
			r8 = (r9 * W[14][1])
			r7 = (r9 * W[12][1])
			r5 = (r9 * W[13][1])
			r9 = fma(r10, W[14][2], r8)
			r8 = fma(r10, W[12][2], r7)
			r7 = fma(r10, W[13][2], r5)
			r10 = fma(r6, W[12][3], r8)
			r8 = fma(r6, W[14][3], r9)
			r9 = fma(r6, W[13][3], r7)
			r6 = (r10 + W[12][4])
			r10 = (r9 + W[13][4])
			r9 = (K[10] + r6)
			r6 = (r8 + W[14][4])
			r8 = (K[14] + r10)
			r10 = (r9 * W[0][1])
			r7 = (K[7] + r6)
			r6 = (r9 * W[1][1])
			r5 = fma(r8, W[0][2], r10)
			r10 = fma(r8, W[1][2], r6)
			r6 = (r9 * W[2][1])
			r11 = fma(r7, W[0][3], r5)
			r5 = fma(r7, W[1][3], r10)
			r10 = fma(r8, W[2][2], r6)
			r6 = (r11 + W[0][4])
			r11 = (r5 + W[1][4])
			r5 = fma(r7, W[2][3], r10)
			r10 = (r5 + W[2][4])
			r5 = (r9 * W[9][1])
			r12 = (r9 * W[3][1])
			r13 = fma(r8, W[3][2], r12)
			r12 = fma(r8, W[9][2], r5)
			r5 = (r6 * W[7][1])
			r14 = (r6 * W[6][1])
			r6 = (r10 + 0.69999998807907104)
			r10 = fma(r11, W[6][2], r14)
			r14 = fma(r11, W[7][2], r5)
			r11 = fma(r6, W[6][3], r10)
			r10 = fma(r7, W[3][3], r13)
			r13 = fma(r6, W[7][3], r14)
			r6 = (r10 + W[3][4])
			r10 = (r9 * W[11][1])
			r14 = (r9 * W[8][1])
			r9 = fma(r6, W[7][4], r13)
			r13 = (1.0 / r9)
			r9 = fma(r8, W[11][2], r10)
			r10 = fma(r8, W[8][2], r14)
			r14 = fma(r7, W[11][3], r9)
			r9 = fma(r6, W[6][4], r11)
			r6 = fma(r7, W[9][3], r12)
			r12 = fma(r7, W[8][3], r10)
			r10 = (r9 * r13)
			r9 = (r14 + W[11][4])
			r14 = (r6 + W[9][4])
			r6 = (r12 + W[8][4])
			r2 = r6
			r4 = r14
			r14 = (r10 * r9)
			r1 = r14
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

