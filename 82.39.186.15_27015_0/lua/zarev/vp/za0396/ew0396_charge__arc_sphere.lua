-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_charge__arc_sphere.lua
local H = ...
local abs = H.abs
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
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
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[4] = (r1 >= r3)
		K[5] = (not K[4])
		if K[4] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[4] then
			r4 = (r2 * 5.0)
			K[8] = f2i(r4)
		else
			K[8] = 0
		end
		if (not K[5]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (r1 + 0)
			r5 = (r4 * 0)
			r6 = fma(r2, 0.125, r5)
			r5 = (r6 * 6.28318548)
			r2 = floor(r6)
			r7 = cos(r5)
			r5 = A.ScaleAttr[1]
			r8 = (0.0 - r2)
			r2 = (r6 + r8)
			r6 = fma(r7, 0.5, 0.5)
			r7 = (r2 >= 0.5)
			r8 = (r7 and 1.0 or 0.0)
			r7 = fma(r2, (-0.10000000149011612), 1.0)
			r2 = fma(r6, (-0.10000000149011612), 1.0)
			r6 = fma(r8, (-0.10000000149011612), 0.10000000149011612)
			r8 = abs(r7)
			r7 = (r8 + (-0.0))
			r8 = (r2 * 1)
			r2 = mn(0.0, r4)
			r4 = (0.0 - r6)
			r6 = (r4 + 1.0)
			r4 = fma(0, r7, r8)
			r7 = (r2 + (-0.0))
			r2 = clamp(r7, 0.0, 1.0)
			r7 = abs(r6)
			r6 = (r7 + (-0.0))
			r7 = (r2 + r5)
			r5 = fma(0, r6, r4)
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = A.ScaleAttr[2]
			r4 = (r3 + (-0.33000001311302185))
			r2 = (r3 >= 0.73000001907348633)
			r8 = (r2 and 1.0 or 0.0)
			r2 = (r3 + 0)
			r9 = (r3 >= 0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = (r3 >= 0.33000001311302185)
			r11 = (r9 and 1.0 or 0.0)
			r9 = fma(r2, 0.87878808951136211, 1.5399999618530273)
			r12 = fma(r10, (-1.5399999618530273), 1.5399999618530273)
			r13 = fma(r2, 0.87878808951136211, 1.5399999618530273)
			r14 = (0.0 - r11)
			r15 = fma(r10, r14, r10)
			r14 = fma(r2, 0.87878808951136211, 1.5399999618530273)
			r2 = A.ScaleAttr[3]
			r16 = fma(0, r4, 1.8300000429153442)
			r17 = fma(0, r4, 1.8300000429153442)
			r18 = fma(0, r4, 1.8300000429153442)
			r4 = fma(r10, (-1.5399999618530273), 1.5399999618530273)
			r19 = fma(r9, r15, r12)
			r12 = (0.0 - r8)
			r9 = fma(r11, r12, r11)
			r11 = (r3 >= 1)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.73000001907348633))
			r3 = A.ScaleAttr[4]
			r20 = fma(r10, (-1.5399999618530273), 1.5399999618530273)
			r10 = fma(r13, r15, r4)
			r13 = fma(r16, r9, r19)
			r16 = A.LocalVecAttr[1]
			r19 = A.LocalVecAttr[2]
			r4 = A.LocalVecAttr[3]
			r21 = (0.0 - r12)
			r22 = fma(r8, r21, r8)
			r8 = fma(r11, (-1.0740744501802268), 1.8300000429153442)
			r21 = fma(r14, r15, r20)
			r20 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r23 = fma(r17, r9, r10)
			r10 = fma(r11, (-1.0740744501802268), 1.8300000429153442)
			r17 = (r1 + D[2][4])
			r1 = fma(r8, r22, r13)
			r8 = fma(r11, (-1.0740744501802268), 1.8300000429153442)
			r11 = fma(r18, r9, r21)
			r18 = fma(r10, r22, r23)
			r23 = (r17 * r17)
			r10 = fma(r12, 1.5399999618530273, r1)
			r1 = fma(r8, r22, r11)
			r22 = fma(r12, 1.5399999618530273, r18)
			r18 = (r23 * 0)
			r23 = (r7 * r10)
			r7 = fma(r12, 1.5399999618530273, r1)
			r1 = (r22 * r6)
			r6 = (r18 * 0.5)
			r22 = (r6 * 0)
			r6 = (r18 * 0.5)
			r12 = (r6 * (-1))
			r6 = (r5 * r23)
			r23 = (r18 * 0.5)
			r18 = (r23 * 0)
			r23 = (r7 * r2)
			r2 = fma(r17, r16, r22)
			r22 = (r5 * r1)
			K[10] = (r6 * D[3][2])
			r6 = (r5 * r23)
			r5 = fma(r17, r19, r12)
			r12 = fma(r2, r3, r20)
			K[12] = (r22 * D[3][3])
			r22 = fma(r17, r4, r18)
			K[7] = (r6 * D[3][4])
			r6 = fma(r5, r3, r15)
			r15 = (r12 * D[4][1])
			r5 = fma(r22, r3, r14)
			r14 = (r12 * D[5][1])
			r3 = fma(r6, D[4][2], r15)
			r15 = (r12 * D[6][1])
			r12 = fma(r6, D[5][2], r14)
			r14 = fma(r5, D[4][3], r3)
			r3 = fma(r6, D[6][2], r15)
			r15 = fma(r5, D[5][3], r12)
			K[11] = (r14 + D[4][4])
			r14 = fma(r5, D[6][3], r3)
			K[9] = (r15 + D[5][4])
			K[6] = (r14 + D[6][4])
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
		if K[4] then
			r1 = i2f(K[8])
		end
		if (not K[5]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[10] * r8)
			r8 = (K[12] * r5)
			r5 = (r6 * W[12][1])
			r9 = (K[7] * r7)
			r7 = (r6 * W[13][1])
			r10 = fma(r8, W[12][2], r5)
			r5 = (r6 * W[14][1])
			r6 = fma(r8, W[13][2], r7)
			r7 = fma(r9, W[12][3], r10)
			r10 = fma(r8, W[14][2], r5)
			r5 = fma(r9, W[13][3], r6)
			r6 = (r7 + W[12][4])
			r7 = fma(r9, W[14][3], r10)
			r9 = (r5 + W[13][4])
			r5 = (K[11] + r6)
			r6 = (r7 + W[14][4])
			r7 = (K[9] + r9)
			r9 = (r5 * W[0][1])
			r10 = (r5 * W[1][1])
			r8 = (K[6] + r6)
			r6 = (r5 * W[2][1])
			r11 = (r5 * W[11][1])
			r12 = (r5 * W[9][1])
			r13 = fma(r7, W[0][2], r9)
			r9 = fma(r7, W[1][2], r10)
			r10 = (r5 * W[3][1])
			r14 = fma(r7, W[2][2], r6)
			r6 = (r5 * W[8][1])
			r5 = fma(r7, W[11][2], r11)
			r11 = fma(r8, W[0][3], r13)
			r13 = fma(r8, W[1][3], r9)
			r9 = fma(r7, W[3][2], r10)
			r10 = fma(r8, W[2][3], r14)
			r14 = fma(r7, W[9][2], r12)
			r12 = fma(r7, W[8][2], r6)
			r6 = (r11 + W[0][4])
			r11 = (r13 + W[1][4])
			r13 = fma(r8, W[3][3], r9)
			r9 = (r10 + W[2][4])
			r10 = fma(r8, W[11][3], r5)
			r5 = fma(r8, W[9][3], r14)
			r14 = (r6 * W[7][1])
			r7 = (r6 * W[6][1])
			r6 = (r13 + W[3][4])
			r13 = (r9 + 0.10000000149011612)
			r9 = fma(r8, W[8][3], r12)
			r12 = (r10 + W[11][4])
			r10 = fma(r11, W[7][2], r14)
			r14 = fma(r11, W[6][2], r7)
			r7 = (r5 + W[9][4])
			r5 = (r9 + W[8][4])
			r9 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r14)
			r13 = fma(r6, W[7][4], r9)
			r9 = fma(r6, W[6][4], r10)
			r6 = (1.0 / r13)
			r13 = (r9 * r6)
			r6 = (r13 * r12)
			r3 = r5
			r4 = r7
			r1 = r6
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

